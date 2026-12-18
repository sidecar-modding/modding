for _, pack in ipairs(sidecar.packs()) do
  for _, weapon in ipairs(sidecar.read_json(pack.path .. "weapons.json")) do
    weapon.id = pack.id .. ":" .. weapon.id
    weapons.add(weapon)
  end
  print("added the weapons of " .. pack.name)
end
