-- Auto Claim Playtime Reward + UI Rayfield
-- Toggle "Auto Claim" On/Off untuk klaim hadiah playtime lewat remote FreeGift.
-- Kalau Rayfield gagal dimuat, otomatis muncul tombol cadangan di layar.
 
if not game:IsLoaded() then
    game.Loaded:Wait()
end
 
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
 
-- ===== PENGATURAN =====
local JUMLAH_HADIAH = 12  -- jumlah hadiah playtime di game (sesuaikan)
local JEDA_KLAIM    = 1   -- detik, jeda antar tiap klaim
local JEDA_ULANG    = 60  -- detik, jeda sebelum mengecek ulang semua hadiah
-- ======================
 
-- Token sesi: menjalankan script lagi akan menggantikan sesi lama
local sesi = {}
_G.AutoClaimSesi = sesi
 
-- Notifikasi bawaan Roblox (tidak butuh Rayfield) supaya status selalu terlihat
local function info(teks)
    print("[AutoClaim] " .. teks)
    task.spawn(function()
        for _ = 1, 5 do
            local berhasil = pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = "Auto Claim",
                    Text = teks,
                    Duration = 6,
                })
            end)
            if berhasil then
                return
            end
            task.wait(1)
        end
    end)
end
 
-- Cari remote di latar belakang supaya UI tidak ikut menunggu
local FreeGift
task.spawn(function()
    local ok, hasil = pcall(function()
        return ReplicatedStorage:WaitForChild("Remotes", 15)
            :WaitForChild("Misc", 15)
            :WaitForChild("FreeGift", 15)
    end)
    if ok and hasil then
        FreeGift = hasil
    else
        info("Remote FreeGift tidak ditemukan. Pastikan kamu ada di game yang benar.")
    end
end)
 
-- Status toggle
local aktif = false
local tombolCadangan -- terisi kalau tombol cadangan dipakai
 
local function setAktif(nilai)
    aktif = nilai
    if tombolCadangan then
        tombolCadangan.Text = nilai and "Auto Claim: ON" or "Auto Claim: OFF"
        tombolCadangan.BackgroundColor3 = nilai and Color3.fromRGB(46, 160, 67) or Color3.fromRGB(170, 50, 50)
    end
    if nilai then
        info(FreeGift and "Auto Claim aktif." or "Auto Claim aktif, menunggu remote FreeGift...")
    else
        info("Auto Claim dimatikan.")
    end
end
 
-- Menunggu selama `detik`, tapi langsung berhenti kalau toggle dimatikan
local function tungguAktif(detik)
    local batas = os.clock() + detik
    while aktif and _G.AutoClaimSesi == sesi and os.clock() < batas do
        task.wait(0.25)
    end
end
 
-- Loop klaim (jalan di latar belakang, hanya mengklaim saat toggle ON)
task.spawn(function()
    while _G.AutoClaimSesi == sesi do
        if aktif and FreeGift then
            for nomor = 1, JUMLAH_HADIAH do
                if not aktif or _G.AutoClaimSesi ~= sesi then break end
                pcall(function()
                    FreeGift:FireServer(nomor)
                end)
                tungguAktif(JEDA_KLAIM)
            end
            tungguAktif(JEDA_ULANG)
        else
            task.wait(0.5)
        end
    end
end)
 
-- ===== UI RAYFIELD =====
local function buatUIRayfield()
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
 
    local Window = Rayfield:CreateWindow({
        Name = "Auto Claim",
        LoadingTitle = "Auto Claim",
        LoadingSubtitle = "Playtime Reward",
        ShowText = "Auto Claim",   -- tombol untuk menampilkan kembali UI di HP
        Theme = "Default",
        ToggleUIKeybind = "K",     -- tekan K untuk menyembunyikan/menampilkan UI
        ConfigurationSaving = { Enabled = false },
        Discord = { Enabled = false },
        KeySystem = false,
    })
 
    local Tab = Window:CreateTab("Main")
 
    Tab:CreateToggle({
        Name = "Auto Claim",
        CurrentValue = false,
        Flag = "AutoClaim",
        Callback = function(Value)
            setAktif(Value)
        end,
    })
end
 
-- ===== UI CADANGAN (dipakai kalau Rayfield gagal) =====
local function buatUICadangan()
    local parent
    pcall(function()
        parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    parent = parent or Players.LocalPlayer:WaitForChild("PlayerGui")
 
    local lama = parent:FindFirstChild("AutoClaimCadangan")
    if lama then
        lama:Destroy()
    end
 
    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoClaimCadangan"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.Parent = parent
 
    local tombol = Instance.new("TextButton")
    tombol.Size = UDim2.new(0, 160, 0, 44)
    tombol.Position = UDim2.new(0, 12, 0.35, 0)
    tombol.BackgroundColor3 = aktif and Color3.fromRGB(46, 160, 67) or Color3.fromRGB(170, 50, 50)
    tombol.TextColor3 = Color3.new(1, 1, 1)
    tombol.Font = Enum.Font.GothamBold
    tombol.TextSize = 16
    tombol.Text = aktif and "Auto Claim: ON" or "Auto Claim: OFF"
    tombol.Parent = gui
 
    local sudut = Instance.new("UICorner")
    sudut.CornerRadius = UDim.new(0, 8)
    sudut.Parent = tombol
 
    tombolCadangan = tombol
    tombol.Activated:Connect(function()
        setAktif(not aktif)
    end)
end
 
-- ===== JALANKAN UI =====
-- Coba Rayfield dulu; kalau gagal atau lebih dari 20 detik, pakai tombol cadangan
local statusUI = "menunggu" -- "menunggu" | "ok" | "gagal"
 
task.spawn(function()
    local ok, err = pcall(buatUIRayfield)
    if ok then
        statusUI = "ok"
    else
        statusUI = "gagal"
        warn("[AutoClaim] Error Rayfield: " .. tostring(err))
    end
end)
 
local mulai = os.clock()
while statusUI == "menunggu" and os.clock() - mulai < 20 do
    task.wait(0.25)
end
 
if statusUI ~= "ok" then
    info("Rayfield gagal dimuat, memakai tombol cadangan.")
    buatUICadangan()
end
 
-- Untuk menghentikan loop klaim sepenuhnya, jalankan:  _G.AutoClaimSesi = nil
 
