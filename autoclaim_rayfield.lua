-- Auto Claim Playtime Reward + UI Rayfield
-- Toggle "Auto Claim" On/Off untuk klaim hadiah playtime lewat remote FreeGift.

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ===== PENGATURAN =====
local JUMLAH_HADIAH = 12  -- jumlah hadiah playtime di game (sesuaikan)
local JEDA_KLAIM    = 1   -- detik, jeda antar tiap klaim
local JEDA_ULANG    = 60  -- detik, jeda sebelum mengecek ulang semua hadiah
-- ======================

-- Token sesi: menjalankan script lagi akan menggantikan sesi lama
local sesi = {}
_G.AutoClaimSesi = sesi

-- Cari remote dengan aman (tidak error kalau path-nya berubah)
local ok, FreeGift = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 10)
        :WaitForChild("Misc", 10)
        :WaitForChild("FreeGift", 10)
end)

if not ok or not FreeGift then
    warn("[AutoClaim] Remote FreeGift tidak ditemukan. Cek lagi path-nya.")
    return
end

-- Muat library Rayfield
local okUI, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not okUI or not Rayfield then
    warn("[AutoClaim] Gagal memuat Rayfield: " .. tostring(Rayfield))
    return
end

-- Status toggle
local aktif = false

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
        if aktif then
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
        aktif = Value
        Rayfield:Notify({
            Title = "Auto Claim",
            Content = Value and "Aktif: hadiah playtime diklaim otomatis." or "Dimatikan.",
            Duration = 3,
        })
    end,
})

-- Untuk menghentikan loop klaim sepenuhnya, jalankan:  _G.AutoClaimSesi = nil
