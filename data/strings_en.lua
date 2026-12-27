-- Every player-facing string. No maths words outside the grown-ups section.
return {
  title = "Unsnappable",
  little = "Little", master = "Master",
  littleAges = "5 - 7", masterAges = "8 - 10",
  remarkTitle = "Unsnappable!",
  remark = "It can't be split into equal bars.",

  -- What customers say. {n} pieces, {r} rows, {k} shares, {stick} the Courier's stick.
  -- "any" is used when a customer has no line of their own for that kind of order.
  say = {
    any = {
      line = { "One loooong bar, please! I want to eat it like a train.", "{n} in a line! My snail wants to race along it." },
      rows = { "{r} rows, please! My lunchbox is very fussy.", "Stack it in {r} rows. My robot only eats rows!" },
      any_box = { "Any box will do. My dog ate the last one!", "Can you box it up? It keeps rolling off my bike!", "A box, please! Any box! I am SO hungry." },
      square = { "A square bar, please, the same on every side!" },
      share = { "{k} of us, and nobody gets a bigger bit!" },
      different_box = { "Same chocolate, new box. Surprise me!" },
      find_stick = { "Which one will never split into equal parts?" },
      all_boxes = { "Show me EVERY box it can make!" },
      wrapped = { "Find out its secret, then wrap it up for me!" },
    },
    twins = {
      rows = { "Two rows! One for me. No, one for ME!", "Two rows, please. We match, so it has to match!" },
      share = { "Half each! We WILL count the pieces.", "Same for both of us, or there will be tickling!" },
    },
    duchess = {
      square = { "A square bar, darling. My castle has square plates!", "Same on every side, please. My corgi insists!",
        "Square, if you can! Round is for hats." },
    },
    collector = {
      find_stick = { "One of these is unsnappable. Can you find it?", "I collect bars that never split. Is there one here?",
        "Try all the trays! I only want the golden kind." },
    },
    prankster = {
      rows = { "{r} rows, hee hee! Easy peasy... or IS it?", "{r} neat rows, please! *giggle*" },
      any_box = { "Put this in a box! Any box! Hee hee hee!", "Bet you can't box this one. Or can you?" },
    },
    dresser = {
      different_box = { "My window has this one already. Make it a new shape!", "Ooh, no, not that box again! Try another." },
      all_boxes = { "I want every box for my window. Ring when that's all!", "Box it, show me, box it again! Ring when you're done." },
      wrapped = { "What wrapper does {n} get? Test it and see!", "{n} needs its proper wrapper. The trays will tell you!" },
    },
    planner = {
      share = { "Party time! {k} plates, and all of them the same!", "{k} hungry pirates are coming. Fair shares, or it's the plank!",
        "{k} birthday monsters want the same amount each!" },
    },
    courier = {
      rows = { "{r} rows of the {stick} stick. My scooter is waiting!", "Beep beep! {r} rows of the {stick} stick, please!" },
      any_box = { "Special delivery! It just needs a box. Any box!", "Beep beep! This one goes in a box, please." },
    },
  },
  -- After a good serve, and after ringing the bell on an order that can't be done.
  thanks = { "Yum yum YUM!", "Best shop EVER!", "Ooh, it's perfect!", "My tummy says thank you!", "Choc-tastic!" },
  caught = { "Ha! You got me!", "You're right, it can't be done!", "Clever you! You spotted it!", "Wow, nothing gets past you!" },

  tool = {
    oven = "Oven", platter = "Platter", pullapart = "Pull-Apart", knife = "Knife", pin = "Rolling Pin",
    pantry = "Pantry", pot = "Melting pot",
  },
  chapter = "Chapter %d",
  grownups = {
    button = "Grown-ups: hold",
    title = "For grown-ups",
    intro = "Children shape chocolate and find out for themselves that some numbers only ever make a line. "
      .. "Once a bar has missed on every tray it is called unsnappable and gets a gold wrapper. "
      .. "These names never appear in play, so use them whenever your child is ready.",
    head = { "In the shop", "What your child finds", "In maths" },
    rows = {
      { family = "stick", n = 7, name = "Stick", what = "Fails on every tray, so it only makes a line.", maths = "Prime number" },
      { family = "stick_slab", n = 15, name = "Stick-slab", what = "Makes a box. One pull leaves only sticks.", maths = "Product of two primes" },
      { family = "deep_slab", n = 12, name = "Deep slab", what = "Makes a box. Needs more pulls to reach sticks.", maths = "Three or more prime factors" },
    },
    tip = "Ringing the bell means \"this can't be done\". Spotting that is a right answer and earns an extra coin.",
    sound = "Sound", on = "on", off = "off",
    reset = "Hold to erase all progress", resetDone = "Progress erased",
  },
}
