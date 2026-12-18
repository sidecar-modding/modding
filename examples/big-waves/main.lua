local health = { Soft = 0.6, Normal = 1, Hard = 1.8 }
waves.scale({ count = sidecar.setting("amount"), health = health[sidecar.setting("toughness")] })

sidecar.on("wave_started", function(wave)
  if sidecar.setting("ambush") and wave % 3 == 0 then
    hud.message("Ambush!")
    world.spawn("runner", 10)
  end
end)
