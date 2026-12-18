enemies.add({
  id = "slime", name = "Big Slime", shape = "sphere", color = "#8dff9a", texture = "slime.png",
  size = 1.9, health = 60, speed = 2.4, damage = 12, frequency = 3,
})
enemies.add({
  id = "slimeling", name = "Slimeling", shape = "sphere", color = "#c8ffb0", texture = "slime.png",
  size = 0.7, health = 8, speed = 4.6, damage = 4, frequency = 0,
})

local children = math.floor(sidecar.setting("children"))
local announced = false

sidecar.on("enemy_killed", function(id)
  if id == "slime" then
    world.spawn("slimeling", children)
    if not announced then
      announced = true
      hud.message("The slime's children are angry!")
    end
  end
end)
