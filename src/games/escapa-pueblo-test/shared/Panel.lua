return function(ui,screen,hud,p,state,I)
 local frame,round,button,label,new=ui.frame,ui.round,ui.button,ui.label,ui.new
 local T=I.t local ink,white,gold,mint="141329","fff5dc","ffcd4d","65ffda"
 local shop,shopText=ui.shortcut(hud,"","Tienda",.541)
 local function edge(obj,c,w) new("UIStroke",obj,{Color=Color3.fromHex(c),Thickness=w or 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
 local function shade(obj,a,b,rot)
  obj.BackgroundColor3=Color3.new(1,1,1)
  new("UIGradient",obj,{Color=ColorSequence.new(Color3.fromHex(a),Color3.fromHex(b)),Rotation=rot or 75})
 end
 local panel=round(frame(screen,.174,.119,.652,.765,ink,.016),17) panel.Visible=false panel.Name="Panel" shade(panel,"45277a","111331",62) edge(panel,"bc88ff",3)
 panel:GetPropertyChangedSignal("Visible"):Connect(function()
  pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,not panel.Visible and p:GetAttribute("Activo")==true) end)
 end)
 local close=button(panel,"×",.9,.046,.075,.089,"dc355d",white)
 edge(close,"ff8ba3",2)
 close.Name="CerrarTienda"
 local tabs,btns={},{ }
 local armed=nil
 local accents={"ffbf43","ff678b","58e4ff","71f3bd","c5a1ff"}
 local function icon(parent,j)
  local wrap=frame(parent,.5,.305,.8,.485,ink,1)
  wrap.AnchorPoint=Vector2.new(.5,.5)
  new("UIAspectRatioConstraint",wrap,{AspectRatio=1})
  local col=accents[j]
  local function block(x,y,w,h,c,angle,r)
   local f=frame(wrap,x,y,w,h,c) f.Rotation=angle or 0
   if r then round(f,r) end return f
  end
  if j==1 then
   block(.055,.055,.89,.89,ink,0,90)
   for k=1,8 do
    local t=k*math.pi/4
    block(.402+.304*math.sin(t),.402+.304*math.cos(t),.196,.196,k%2==0 and col or white,0,80)
   end
   block(.38,.38,.24,.24,"f93576",45,3)
  elseif j==2 then
   block(.14,.33,.72,.61,ink,0,5)
   block(.25,.07,.5,.46,col,-7,3)
   block(.25,.38,.52,.1,ink,-7)
   block(.035,.45,.93,.14,col,-7,3)
   for _,x in {.22,.58} do block(x,.647,.207,.153,white,x<.4 and 14 or -14,4) end
  elseif j==3 then
   block(.13,.29,.66,.58,ink,45,5) block(.04,.105,.88,.52,ink,0,3)
   block(.19,.20,.58,.42,col,0,3) block(.336,.367,.32,.32,white,45)
  elseif j==4 then
   block(.1,.3,.8,.64,ink,0,4) block(.04,.23,.92,.26,col,0,3)
   block(.427,.26,.146,.68,white) block(.223,.065,.25,.25,col,45,3) block(.526,.065,.25,.25,col,45,3)
  else
   block(.056,.535,.888,.37,ink,0,3)
   for k=0,2 do block(.078+k*.297,k==1 and .123 or .286,.255,.49,col,0,4) end
   block(.407,.56,.19,.19,white,45)
  end
 end
 local function selectTab(idx)
  if state:GetAttribute("Fase")~="Plaza" then idx=3 end
  armed=nil
  for i,f in tabs do
   local active=i==idx
   f.Visible=active
   local b=btns[i]
   b.BackgroundColor3=Color3.fromHex(active and "332057" or "211939")
   b.UIStroke.Color=Color3.fromHex(active and accents[i] or "574474")
   b.UIStroke.Thickness=active and 3 or 1
   b.TextLabel.TextColor3=Color3.fromHex(active and accents[i] or white)
   b.Line.Visible=active
  end
 end
 for j,name in {"RULETA","DISFRACES","EQUIPO","PREMIOS","PASE"} do
  local b=button(panel,name,.021+(j-1)*.175,.026,.16,.14,ink,white)
  btns[j]=b b.Name="Tab"..j edge(b,accents[j],1)
  b.TextLabel.Size=UDim2.fromScale(.956,.276) b.TextLabel.Position=UDim2.fromScale(.022,.612)
  local stripe=round(frame(b,.21,.957,.58,.046,accents[j]),4) stripe.Name="Line"
  icon(b,j)
  tabs[j]=frame(panel,.04,.201,.92,.742,ink,1)
  b.Activated:Connect(function() selectTab(j) end)
 end
 selectTab(1)
 shop.Activated:Connect(function()
  selectTab(state:GetAttribute("Fase")=="Plaza" and 1 or 3)
  panel.Visible=true
 end)
 close.Activated:Connect(function() panel.Visible=false end)
 local remote=state:WaitForChild("Tienda")
 local catalog=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
 local names={"El Conde Carmesí","Bruja del Eclipse","Rey de la Niebla","Guardián del Maíz"}
 local display=game.ReplicatedStorage:WaitForChild("Maniquies")
 local function portrait(parent,j,x,y,w,h)
  local vp=new("ViewportFrame",parent,{BackgroundTransparency=1,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),Ambient=Color3.fromRGB(178,163,185),LightColor=Color3.fromRGB(255,233,208),LightDirection=Vector3.new(.48,-.43,1)})
  local doll=display:WaitForChild(tostring(j)):Clone() doll.Parent=vp
  local camera=new("Camera",vp,{FieldOfView=39}) vp.CurrentCamera=camera
  camera.CFrame=CFrame.lookAt(Vector3.new(1.27,1.77,-6.7),Vector3.new(0,1.1,0))
  return doll
 end
 local colors={"d01c54","8636ce","007d99","d45312"}
 local holder=frame(tabs[1],.01,.025,.51,.96,ink,1)
 local wheel=round(frame(holder,.5,.5,1,1,"342059"),1000) edge(wheel,"ffd85a",5)
 wheel.AnchorPoint=Vector2.new(.5,.5)
 new("UIAspectRatioConstraint",wheel,{AspectRatio=1})
 local costumes={}
 for j,name in names do
  local a=(j-1)*math.pi/2
  local bubble=round(frame(wheel,.5+.265*math.sin(a),.5-.265*math.cos(a),.369,.369,colors[j]),1000)
  edge(bubble,"fff0cd",2)
  bubble.AnchorPoint=Vector2.new(.5,.5) bubble.Rotation=90*(j-1)
  portrait(bubble,j,.09,0,.82,.66)
  label(bubble,"25%",.15,.67,.7,.18,gold)
  local b=button(tabs[2],name,.055+((j-1)%2)*.459,.17+math.floor((j-1)/2)*.277,.43,.235,colors[j],white)
  b.Name="Traje"..j edge(b,"d6baff",2)
  shade(b,({"ec3257","a763fc","15bbc0","ff961f"})[j],colors[j])
  b.TextLabel.Position=UDim2.fromScale(.36,.095) b.TextLabel.Size=UDim2.fromScale(.602,.81) b.TextLabel.TextWrapped=true
  local doll=portrait(b,j,.016,.028,.34,.951)
  game:GetService("RunService").RenderStepped:Connect(function()
   if panel.Visible and tabs[2].Visible then doll:PivotTo(CFrame.Angles(0,math.sin(os.clock()*1.4+j)*.28,0)) end
  end)
  b.Activated:Connect(function()
   if not p:GetAttribute("Traje"..j) and armed~=j then armed=j return end
   armed=nil remote:FireServer("Vestir",j)
   if p:GetAttribute("Traje"..j) or (p:GetAttribute("Monedas") or 0)>=catalog.trajes[j]-(p:GetAttribute("Vale"..j) or 0) then panel.Visible=false end
  end)
  costumes[j]=b
 end
 local tip=label(holder,"▼",.42,-.046,.16,.136,gold)
 new("UIStroke",tip,{Color=Color3.fromHex(ink),Thickness=2})
 for i=1,24 do
  local a=i*math.pi/12
  local dot=round(frame(wheel,.486+.462*math.cos(a),.486+.462*math.sin(a),.028,.028,i%2==0 and "fff5bc" or "fd9140"),50)
 end
 local hub=round(frame(wheel,.42,.42,.16,.16,"ffbf29"),100) edge(hub,"fff7cc",2)
 label(hub,"★",.03,.04,.94,.9,"7e3045")
 local suitTitle=label(tabs[2],"Disfraces por monedas",.05,0,.9,.101,mint)
 local off=button(tabs[2],"Quitar disfraz",.16,.774,.68,.165,"45435c",white)
 off.Activated:Connect(function() remote:FireServer("Vestir",0) panel.Visible=false end)
 local blurb=label(tabs[1],"",.544,.022,.455,.34,white,Enum.Font.GothamBold)
 blurb.TextWrapped=true
 local result=label(tabs[1],"",.54,.382,.455,.186,mint)
 result.TextWrapped=true
 local spin,spinText=button(tabs[1],"GIRAR GRATIS",.555,.612,.428,.19,gold,ink)
 spin.Name="Girar" edge(spin,"ff982a",3)
 local balance=label(tabs[1],"",.543,.84,.452,.109,white)
 local busy,received,refund=false,nil,0
 spin.Activated:Connect(function()
  if busy or state:GetAttribute("Fase")~="Plaza" then return end
  local used=(p:GetAttribute("Giros") or 0)==0
  if used and armed~="Extra" then armed="Extra" return end
  armed=nil remote:FireServer("Girar",used and "Extra" or "Gratis")
 end)
 remote.OnClientEvent:Connect(function(id,back)
  busy=true result.Text=""
  local stop=math.ceil(wheel.Rotation/360)*360+1440-(id-1)*90
  local tw=game.TweenService:Create(wheel,TweenInfo.new(2.55,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Rotation=stop})
  tw:Play() tw.Completed:Wait() received=id refund=back or 0 busy=false
 end)
 local demo=catalog.simulacion
 local config=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Productos)
 local ms=game:GetService("MarketplaceService")
 local purchase,uses,prices={},{},{}
 if demo then label(tabs[3],"PRUEBA GRATIS • Equipo por sesión",.01,0,.98,.115,mint) end
 for j,key in {"Luz","Luna"} do
  local item=config[key]
  local row=round(frame(tabs[3],.015,.152+(j-1)*.421,.97,.384,"302e49"))
  shade(row,j==1 and "713255" or "244180","251a48") edge(row,j==1 and "ff7093" or "5ec7ff",2)
  local vp=new("ViewportFrame",row,{BackgroundTransparency=1,Size=UDim2.fromScale(.18,.9),Position=UDim2.fromScale(.005,.045),Ambient=Color3.fromRGB(165,153,192),LightColor=Color3.fromRGB(255,241,191)})
  local model=game.ReplicatedStorage:WaitForChild("Icono"..key):Clone() model.Parent=vp
  local camera=new("Camera",vp,{FieldOfView=42}) vp.CurrentCamera=camera
  camera.CFrame=CFrame.lookAt(Vector3.new(2.7,1.5,4.7),Vector3.zero)
  game:GetService("RunService").RenderStepped:Connect(function()
   if panel.Visible and tabs[3].Visible then model:PivotTo(CFrame.Angles(.04,.38*math.sin(os.clock()*1.8),-.2)) end
  end)
  label(row,item.nombre,.19,.092,.426,.298,gold)
  local desc=label(row,item.detalle,.185,.429,.43,.478,white,Enum.Font.GothamMedium) desc.TextWrapped=true
  local buy,tx=button(row,"",.64,.211,.334,.583,mint,ink) buy.Name="Comprar"..key
  purchase[key]=tx
  if catalog.ventas and item.id>0 then
   task.spawn(function()
    local ok,info=pcall(function() return ms:GetProductInfoAsync(item.id,Enum.InfoType.Product) end)
    if ok and info.IsForSale then prices[key]=info.PriceInRobux end
   end)
  end
  buy.Activated:Connect(function()
   if not catalog.permite(state,key,true) then return end
   if demo then remote:FireServer("Prueba",key) panel.Visible=false
   elseif prices[key] and p:GetAttribute("EquipoListo") then ms:PromptProductPurchase(p,item.id) end
  end)
  local b,l=button(hud,"",.019,.433+(j-1)*.108,.171,.094,j==1 and "dd354b" or "3062ae",white)
  b.Name="Usar"..key b.Visible=false
  b.Activated:Connect(function() remote:FireServer("Usar",key) end)
  uses[key]=l
 end
 local fair=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").FeriaUI)(ui,screen,hud,p,state,I,tabs,selectTab,panel,remote,edge,shade)
 local function refresh()
  fair()
  local lobby=state:GetAttribute("Fase")=="Plaza"
  local phase=state:GetAttribute("Fase")
  shop.Visible=not p:GetAttribute("EnEspera") and (lobby or ((phase=="Casa" or phase=="Noche") and not p:GetAttribute("Gano")))
  shopText.Text=T(lobby and "TIENDA" or "EQUIPO")
  for i,b in btns do
   b.Visible=lobby or i==3
   if i==3 then
    b.Position=UDim2.fromScale(lobby and .371 or .34,.026)
    b.Size=UDim2.fromScale(lobby and .16 or .32,.14)
   end
  end
  if not panel.Visible then armed=nil end
  blurb.Text=T("25% por traje. Descuento de %s. Si ya es tuyo, recibís 50 monedas.",catalog.abono)
  if received and not busy then
   result.Text=refund>0 and "+ ◆ "..refund or (p:GetAttribute("Traje"..received) and "✓ " or "−◆ "..catalog.abono.."  ")..T(names[received])
  elseif not busy then result.Text=T("1 giro gratis por escape") end
  local free=p:GetAttribute("Giros") or 0
  local cash=p:GetAttribute("Monedas") or 0
  balance.Text="◆ "..cash.."   •   "..T("Giros").." ×"..free
  spinText.Text=busy and "…" or (free==0 and ((armed=="Extra" and T("Confirmar") or T("Girar")).."  ◆ "..catalog.giro) or T("GIRAR GRATIS"))
  spin.BackgroundColor3=Color3.fromHex(free==0 and "72ffde" or gold)
  suitTitle.Text=T("Disfraces por monedas").."   •   ◆ "..cash
  for id,b in costumes do
   local owned=p:GetAttribute("Traje"..id)
   local price=catalog.trajes[id]-(p:GetAttribute("Vale"..id) or 0)
   local text=T(names[id])
   if not owned then
    if armed==id then text=cash<price and T("Te faltan %s monedas",price-cash) or T("Confirmar").."  ◆ "..price
    else text..="\n◆ "..price end
   else text..=p:GetAttribute("TrajeActivo")==id and "  ✓" or "\n"..T("Equipar") end
   b.TextLabel.Text=text b.BackgroundTransparency=.02
  end
  for key,tx in purchase do
   local item=config[key]
   local count=p:GetAttribute(key) or 0
   tx.Parent.Visible=catalog.permite(state,key,true)
   tx.Text=demo and (T("Probar").." • "..item.precio.." Robux") or (p:GetAttribute("EquipoListo") and prices[key] and prices[key].." Robux" or T("No disponible"))
   local phase=state:GetAttribute("Fase")
   uses[key].Parent.Visible=not p:GetAttribute("EnEspera") and count>0 and catalog.permite(state,key) and not p:GetAttribute("Gano")
   uses[key].Text=T(key=="Luz" and "DISPARAR" or "ESCUDO").." ×"..count
  end
 end
 state:GetAttributeChangedSignal("Fase"):Connect(function() panel.Visible=false selectTab(1) refresh() end)
 p:GetAttributeChangedSignal("Gano"):Connect(function() panel.Visible=false end)
 task.spawn(function() while screen.Parent do refresh() task.wait(.18) end end)
end