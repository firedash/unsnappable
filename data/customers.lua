-- pays: coins for a finished order. The rest is how game/customer.lua draws them.
return {
  regular   = { pays = 1, looks = {
    { skin = "#F2C9A1", top = "#5B8DB8", hair = "#5A3A22", hat = "none" },
    { skin = "#8D5A3B", top = "#D98E4A", hair = "#2B1B12", hat = "beanie" },
    { skin = "#E0AC7E", top = "#7FA65A", hair = "#A6572B", hat = "bun" },
    { skin = "#C68A5E", top = "#B8697F", hair = "#1F1A17", hat = "cap" },
  } },
  twins     = { pays = 1, pair = true, looks = { { skin = "#EBBB90", top = "#E07A5F", hair = "#C8641F", hat = "tuft" } } },
  duchess   = { pays = 1, looks = { { skin = "#F4D3B5", top = "#8A4F7D", hair = "#D9D4CC", hat = "tiara" } } },
  collector = { pays = 2, looks = { { skin = "#D9A273", top = "#3D5A4C", hair = "#6B6B6B", hat = "tophat", monocle = true } } },
  prankster = { pays = 1, looks = { { skin = "#EFC29A", top = "#C0392B", hair = "#E08A1E", hat = "jester" } } },
  dresser   = { pays = 1, looks = { { skin = "#A66E47", top = "#2F6F8F", hair = "#1E1410", hat = "beret" } } },
  planner   = { pays = 1, looks = { { skin = "#F0C49C", top = "#E3A63B", hair = "#7A2E1D", hat = "party" } } },
  courier   = { pays = 1, looks = { { skin = "#B97B50", top = "#46628C", hair = "#2A1D15", hat = "peaked" } } },
}
