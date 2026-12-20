local Run=game:GetService("RunService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local u=UDim2.fromScale
return function(ui,screen,hud,p,state,I,sound)
 local frame,round,button,label,new=ui.frame,ui.round,ui.button,ui.label,ui.new
 local cam=workspace.CurrentCamera
 local theme=require(script.Parent.PuebloHud)
 local mint,white,ink,gold=theme.Mint,theme.Cream,theme.Ink,theme.Gold
 local coin=round(frame(hud,.018,.231,.144,.072,"242044",.06),21)
 local num=label(coin,"0",.35,.14,.58,.72,gold)
 local mark=round(frame(coin,.046,.12,.29,.76,"ffad18"),100)
 new("UIAspectRatioConstraint",mark,{AspectRatio=1})
 label(mark,"◆",.12,.09,.76,.81,"fff8a4")
 local leave=button(hud,theme.Exit,.407,.64,.186,.079,mint,ink)
 leave.Name="Salir" leave.Visible=false
 local hiddenTop=frame(hud,0,0,1,.21,"060411",.18)
 local hiddenLow=frame(hud,0,.75,1,.25,"060411",.18)
 hiddenTop.Visible=false hiddenLow.Visible=false
 local danger=round(frame(hud,.36,.33,.28,.07,"b12442")) danger.Visible=false
 label(danger,"¡TRAMPA!",.06,.08,.88,.84)
 local over=frame(screen,0,0,1,1,"0b0619",.1) over.Visible=false over.Name="Captura"
 local card=round(frame(over,.265,.237,.47,.555,"251a3b"),19)
 new("UIStroke",card,{Color=Color3.fromHex("ad63cd"),Thickness=3})
 local head=label(card,"¡TE ATRAPÓ!",.05,.054,.9,.17,"ff7181")
 local subtitle=label(card,"Conservás tus monedas y las llaves del grupo.",.072,.25,.856,.135,white,Enum.Font.GothamMedium)
 subtitle.TextWrapped=true
 local normal=subtitle.Text
 local function life() return p:GetAttribute("ContinueLife") end
 local retry,retryText=button(card,"CONTINUAR",.093,.413,.814,.18,mint,ink)
 local watch,wt=button(card,"ESPECTAR",.093,.691,.393,.183,"6650bc",white)
 local quit=button(card,"MENÚ",.52,.691,.387,.183,"523a67",white)
 retry.Name="Continuar" watch.Name="Espectar" quit.Name="Menu"
 local spect=round(frame(over,.236,.816,.528,.12,ink,.06)) spect.Visible=false
 local nextFriend=button(spect,"›",.85,.11,.124,.78,"ad64de",white)
 local back=button(spect,"VOLVER",.026,.11,.32,.78,mint,ink)
 local friendName=label(spect,"",.36,.18,.46,.64)
 local function list()
  local t={}
  for _,q in game.Players:GetPlayers() do
   if p:GetAttribute("EnCiudad")==q:GetAttribute("EnCiudad") and p~=q and not q:GetAttribute("EnEspera") and q:GetAttribute("Activo") and not q:GetAttribute("Fuera") and q.Character and q.Character:FindFirstChildOfClass("Humanoid") then table.insert(t,q) end
  end
  return t
 end
 local function follow(q)
  cam.CameraType=Enum.CameraType.Custom
  if q.Character then cam.CameraSubject=q.Character:FindFirstChildOfClass("Humanoid") end
 end
 local target
 local function stop()
  spect.Visible=false card.Visible=true over.BackgroundTransparency=.12 target=nil follow(p)
 end
 local function spectate()
  local active=list()
  if #active==0 then stop() return end
  target=active[((table.find(active,target) or 0)%#active)+1]
  spect.Visible=true card.Visible=false over.BackgroundTransparency=1
  friendName.Text=target.DisplayName follow(target)
 end
 watch.Activated:Connect(spectate) nextFriend.Activated:Connect(spectate) back.Activated:Connect(stop)
 local product=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Productos).Continuacion
 local catalog=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
 local demo=catalog.simulacion
 local market=game:GetService("MarketplaceService")
 local price,opening,requested
 local note=label(card,"",.05,.612,.9,.068,gold,Enum.Font.GothamBold)
 local function credit() return (p:GetAttribute("Continuacion") or 0)>0 end
 local function offer()
  local active=catalog.permite(state,"Continuacion")
  subtitle.Text=normal
  if p:GetAttribute("EnCiudad") then
   local remaining=math.ceil((p:GetAttribute("ContinueUntil") or 0)-workspace:GetServerTimeNow())
   active=life()~=nil and remaining>0
   subtitle.Text="Volvé con escudo • "..math.max(0,remaining).." s"
  end
  local canUse=active and p:GetAttribute("EquipoListo")==true and (demo or credit() or price~=nil)
  retry.Active=canUse and not opening
  retry.Selectable=retry.Active
  retry.AutoButtonColor=retry.Active
  retry.BackgroundColor3=Color3.fromHex(canUse and mint or "aaa6bc")
  local text=I.t("No disponible")
  note.Text=""
  if canUse then
   if demo then
    text=I.t("CONTINUAR").."  •  "..product.precio.." Robux"
    note.Text=I.t("BETA • Prueba gratis, sin cobro")
   elseif credit() then
    text=I.t("USAR CONTINUACIÓN").."  ×"..p:GetAttribute("Continuacion")
    note.Text=I.t("Ya la tenés • Sin cargo adicional")
   else
    text=I.t("CONTINUAR").."  •  "..price.." Robux"
    note.Text=I.t("Una continuación • Un solo uso")
   end
  end
  retryText.Text=opening and "…" or text
 end
 if catalog.ventas and product.id>0 then
  task.spawn(function()
   local ok,info=pcall(market.GetProductInfoAsync,market,product.id,Enum.InfoType.Product)
   if ok and info.IsForSale and type(info.PriceInRobux)=="number" then price=info.PriceInRobux end
   offer()
  end)
  market.PromptProductPurchaseFinished:Connect(function(id,item,bought)
   if id~=p.UserId or item~=product.id then return end
   -- Cerrar el aviso no concede la compra. Solo sirve el saldo enviado por el servidor.
   if not bought then requested=nil opening=false offer() end
  end)
 end
 p:GetAttributeChangedSignal("Continuacion"):Connect(function()
  if requested and requested.life==life() and (life() or (requested.round==state:GetAttribute("Ronda") and requested.mode==state:GetAttribute("Modo"))) and credit() and p:GetAttribute("Fuera") and card.Visible then
   requested=nil
   state.Tienda:FireServer("Usar","Continuacion",life())
  end
  opening=false offer()
 end)
 retry.Activated:Connect(function()
  if not retry.Active or not p:GetAttribute("Fuera") or not card.Visible then return end
  if demo then state.Tienda:FireServer("Prueba","Continuacion",life())
  elseif credit() then state.Tienda:FireServer("Usar","Continuacion",life())
  elseif price and p:GetAttribute("EquipoListo") and product.id>0 then
   local token={life=life(),round=state:GetAttribute("Ronda"),mode=state:GetAttribute("Modo")}
   requested=token opening=true offer()
   if life() then game.ReplicatedStorage.CiudadApagon:FireServer("checkout") end
   local ok=pcall(market.PromptProductPurchase,market,p,product.id)
   if not ok then requested=nil opening=false offer() end
   -- Si el recibo tarda, el crédito se conserva para usarlo manualmente.
   task.delay(60,function()
    if requested==token then requested=nil opening=false offer() end
   end)
  end
 end)
 quit.Activated:Connect(function()
  if p:GetAttribute("EnCiudad") then game.ReplicatedStorage.CiudadApagon:FireServer("leave")
  else state.Regresar:FireServer("Menu") end
 end)
 leave.Activated:Connect(function() state.Salir:FireServer() end)
 local scare=new("ViewportFrame",over,{Position=u(0,0),Size=u(1,1),BackgroundColor3=Color3.fromHex("220915"),LightColor=Color3.fromHex("ff8c43"),Ambient=Color3.fromHex("9b492e"),LightDirection=V(0,-.4,-1),Visible=false})
 local camera=new("Camera",scare,{FieldOfView=52})
 scare.CurrentCamera=camera
 local template=game.ReplicatedStorage:WaitForChild("Susto"):Clone()
 template:PivotTo(C())
 local poseVigia,vigia,mask
 local function resetScare()
  scare.Visible=false
  template.Parent=nil
  if vigia then vigia:Destroy() end
  poseVigia,vigia,mask=nil,nil,nil
 end
 local started=0
 local function caught()
  resetScare()
  local out=p:GetAttribute("Fuera")
  requested=nil opening=false offer()
  over.Visible=out==true
  stop()
  if not out then
   scare.Visible=false
   if p:GetAttribute("Activo") then hud.Visible=true end
   return
  end
  hud.Visible=false
  if screen:FindFirstChild("Panel") then screen.Panel.Visible=false end
  if p:GetAttribute("EnCiudad") or (state:GetAttribute("Fase")=="Noche" and state:GetAttribute("Monstruo")=="Vigia") then
   poseVigia,vigia,mask=require(script.Parent.Vigia)(scare)
  else
   template.Parent=scare
  end
  started=os.clock() scare.Visible=true card.Visible=false
  local capture=started
  sound("susto")
  task.delay(1.16,function()
   if capture==started and p:GetAttribute("Fuera") then
    offer() resetScare() card.Visible=true watch.Visible=#list()>0
    quit.Position=u(watch.Visible and .52 or .303,.691)
   end
  end)
 end
 p:GetAttributeChangedSignal("Fuera"):Connect(caught)
 p:GetAttributeChangedSignal("Dentro"):Connect(function()
  local active=p:GetAttribute("Dentro")~=nil
  leave.Visible=active hiddenLow.Visible=active hiddenTop.Visible=active
  if not active then
   follow(p)
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local v=root.Position cam.CFrame=CFrame.lookAt(v+root.CFrame.LookVector*5+V(0,2.2,0),v+V(0,1,0))
   end
  end
 end)
 p:GetAttributeChangedSignal("Trampa"):Connect(function() danger.Visible=p:GetAttribute("Trampa")==true if danger.Visible then sound("trampa") end end)
 local count=0
 p:GetAttributeChangedSignal("Monedas"):Connect(function()
  local n=p:GetAttribute("Monedas") or 0 num.Text=tostring(n)
  if n>count then
   sound("moneda")
   mark.Rotation=-28
   game.TweenService:Create(mark,TweenInfo.new(.32),{Rotation=0}):Play()
  end
  count=n
 end)
 local cache={}
 local function refresh()
  cache={}
  local house=workspace:FindFirstChild("Laberinto")
  if not house then return end
  for _,m in house:GetChildren() do if m.Name=="Moneda" then table.insert(cache,{m,m:GetPivot()}) end end
 end
 state:GetAttributeChangedSignal("Fase"):Connect(function() task.delay(.65,refresh) end)
 workspace.ChildAdded:Connect(function(m) if m.Name=="Laberinto" then task.delay(1.1,refresh) end end)
 refresh()
 local function localize(q)
  if q:IsA("ProximityPrompt") and q:GetAttribute("Clave") then
   q.AutoLocalize=false q.ActionText=I.t(q:GetAttribute("Clave")) q.ObjectText=I.t(q:GetAttribute("Tipo"))
  end
 end
 local last,tickAt,locale=0,0,0
 Run:BindToRenderStep("CasaInterior",Enum.RenderPriority.Camera.Value+3,function()
  local t=os.clock()
  local cf=p:GetAttribute("Dentro")
  if cf then cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=cf*R(0,math.sin(t*.71)*.24,0) end
  if scare.Visible then
   local d=t-started
   local hit=math.exp(-((d-.31)^2)/.028)+.58*math.exp(-((d-.8)^2)/.018)
   local lean=.135*math.sin(d*11-.7)+.035*math.sin(d*43)*hit
   if poseVigia then
    poseVigia(C(),d*9)
    local distance=6.9+11*math.exp(-d*12)-1.2*hit
    local face=mask.CFrame
    local eye=face:PointToWorldSpace(V(.08*math.sin(d*44)*hit,-.22,-distance))
    camera.CFrame=CFrame.lookAt(eye,face.Position)*R(0,0,-lean*.48)
   else
   template:PivotTo(C(.18*math.sin(d*13),4.73+.08*math.cos(d*21),.19*hit)*R(.05*math.sin(d*12),.19*math.sin(d*10),lean)*C(0,-4.73,0))
   camera.CFrame=CFrame.lookAt(V(.04*math.sin(d*44)*hit,4.68,3.37+4.8*math.exp(-d*13)-.47*hit),V(0,4.73,0))*R(0,0,-lean*.34)
   end
  end
  if t>=tickAt then
   tickAt=t+.67
   if over.Visible then offer() watch.Visible=#list()>0 quit.Position=u(watch.Visible and .52 or .303,.691) if target and not table.find(list(),target) then spectate() end end
   if state:GetAttribute("Fase")=="Casa" and workspace:FindFirstChild("Laberinto") then
    if locale~=I.id or not workspace.Laberinto:GetAttribute("ListoUI") then
     for _,q in workspace.Laberinto:GetDescendants() do localize(q) end
     workspace.Laberinto:SetAttribute("ListoUI",true) locale=I.id
    end
   end
  end
  if t-last<.045 then return end last=t
  if state:GetAttribute("Fase")=="Casa" then
   for _,entry in cache do
    if entry[1].Parent and (entry[2].Position-cam.CFrame.Position).Magnitude<65 then
     entry[1]:PivotTo(entry[2]*C(0,.24*math.sin(t*3+entry[2].X),0)*R(0,t*2.25,0))
    end
   end
  end
 end)
end
