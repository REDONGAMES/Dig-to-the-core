-- Client playtest. Use a disposable copy of the wallet, no sales or currency writes.
local p=game.Players.LocalPlayer
local gui=p.PlayerGui
local shop=require(p.PlayerScripts.FirstHUD.ShopFront)
local upper=gui.DTCWalletBar:Clone()
upper.Name="PreviewWallet"
upper.Enabled=true
upper.Parent=gui
game.Debris:AddItem(upper,4)
local row=upper.Balances
row.Visible=true
row.Position=UDim2.fromOffset(150,5)
row:SetAttribute("ShopTarget","950")
task.wait(.08)
assert(not gui:FindFirstChild("GemFlight") and not gui:FindFirstChild("CoinFlight"))
shop.payout(row,row.Personal.Coin.Image,750,200,950,upper.AbsoluteSize*.68)
local camera=workspace.CurrentCamera
local pos=camera.CFrame.Position+camera.CFrame.LookVector*8
shop.gemFlight(row,1,pos)
shop.gemFlight(row,2,pos)
task.wait(.38)
local coins=assert(gui:FindFirstChild("CoinFlight"),"coin layer missing")
local gems=assert(gui:FindFirstChild("GemFlight"),"gem layer missing")
assert(coins.DisplayOrder>gui.FirstPlay16.DisplayOrder)
local a=coins.Coin.AbsolutePosition
assert(coins.Coin.Visible and gems.SharedGem.Visible)
assert(coins.Coin.Image==row.Personal.Coin.Image and gems.SharedGem.Image==row.Shared.SharedGem.Image)
task.wait(.55)
assert(coins.Gain.Visible and gems.Gain.Visible)
assert(coins.Gain.Text=="+750" and (gems.Gain.Text=="공동 보석 +3" or gems.Gain.Text=="+3"))
assert(row.Personal.Balance.Text=="950")
assert((coins.Coin.AbsolutePosition-a).Magnitude>10)
task.wait(1.2)
assert(not coins.Parent and not gems.Parent)
upper:Destroy()
return "PASS: coin flight, wallet count, 3 combined gems, overlay, cleanup"
