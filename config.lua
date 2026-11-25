Config = {}

-- Language file in locales/. 'auto' follows the ox:locale convar.
Config.Locale = 'en'

-- Printed on every copy. Edition numbers count days since `founded`
-- (the default is the day Los Santos opened to the public).
Config.Paper = {
    name = 'Los Santos Meteor',
    motto = 'Bad news travels fast. We print it daily.',
    price = '$1.00',
    city = 'Los Santos, San Andreas',
    founded = { year = 2013, month = 9, day = 17 },
    -- A new edition goes to press at this server hour (0-23).
    pressHour = 5,
    -- 'fahrenheit' or 'celsius' for the weather page.
    temperature = 'fahrenheit',
    -- Print how many players took today's paper on the front page.
    circulation = true,
}

-- Newspaper stands that hand out papers. Every vanilla dispenser is listed;
-- models missing from the game build are skipped at start.
Config.Stands = {
    enabled = true,
    -- 'prompt' shows cortex-lib's 3D prompt on the stand while cortex-lib runs,
    -- and the native help text otherwise.
    -- 'ox_target' or 'qb-target' register the stands with that resource instead.
    interaction = 'prompt',
    distance = 1.4,
    models = {
        'prop_news_disp_01a', 'prop_news_disp_02a', 'prop_news_disp_02a_s',
        'prop_news_disp_02b', 'prop_news_disp_02c', 'prop_news_disp_02d',
        'prop_news_disp_02e', 'prop_news_disp_03a', 'prop_news_disp_03c',
        'prop_news_disp_05a', 'prop_news_disp_06a',
    },
}

-- Remappable keys (Settings > Key Bindings > FiveM). `use` takes a paper
-- at a stand or off the ground and reads the one in your hand; the others
-- only act while you hold a paper. /newspaper takes a pocketed paper out.
Config.Keys = {
    use = 'E',
    throw = 'G',
    stow = 'X',
}

-- Props and animations. The first model that exists in the game build wins.
-- w_am_papers_xm3 is the Los Santos Meteor bundle from Los Santos Drug Wars
-- (game build 2802 or newer).
Config.Props = {
    -- The bundle's own throwable weapon. When the game build has it, the paper
    -- in your hand is that weapon, held with GTA's grip and idle, and `held`
    -- is only what lands when you throw or drop it. Set false to attach the
    -- `held` prop and play Anims.hold instead.
    weapon = 'WEAPON_ACIDPACKAGE',
    held = {
        { model = 'w_am_papers_xm3', bone = 28422, offset = vec3(0.0, 0.0, 0.0), rotation = vec3(0.0, 0.0, 0.0) },
        { model = 'prop_cliff_paper', bone = 28422, offset = vec3(0.05, 0.0, -0.02), rotation = vec3(-80.0, 0.0, 0.0) },
    },
    reading = {
        { model = 'ng_proc_paper_news_meteor', bone = 60309, offset = vec3(0.159, 0.029, -0.01), rotation = vec3(91.0, 0.0087, 0.5) },
        { model = 'ng_proc_paper_news_quik', bone = 60309, offset = vec3(0.159, 0.029, -0.01), rotation = vec3(91.0, 0.0087, 0.5) },
        { model = 'prop_cliff_paper', bone = 60309, offset = vec3(0.097, -0.028, -0.017), rotation = vec3(107.4, 3.2712, -10.508) },
    },
}

Config.Anims = {
    grab = { dict = 'anim@scripted@player@freemode@tun_prep_ig1_grab_low@male@', clip = 'grab_low', attachAt = 0.42 },
    grabHeeled = { dict = 'anim@scripted@player@freemode@tun_prep_ig1_grab_low@heeled@', clip = 'grab_low', attachAt = 0.42 },
    pickup = { dict = 'pickup_object', clip = 'pickup_low', attachAt = 0.35 },
    hold = { dict = 'weapons@projectile@', clip = 'grip_idle' },
    read = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a' },
    throw = { dict = 'weapons@projectile@', clip = 'throw_m_fb_stand', releaseAt = 0.36, from = 0.2, speed = 1.4, blend = 8.0 },
}

-- Throwing. A thrown paper stays in the world for anyone to pick up and read.
-- Pickups need OneSync; without it thrown papers are removed when they land.
-- While the paper is held as a weapon, right click aims and left click throws.
Config.Throw = {
    enabled = true,
    speed = 11.0,      -- metres per second; the paper arcs onto whatever the crosshair points at
    lift = 3.0,        -- upward speed when nothing is in front of the crosshair
    range = 35.0,      -- furthest throw in metres
    lifetime = 300,    -- seconds before the server clears a thrown paper
    perPlayer = 3,     -- thrown papers one player can have in the world
    worldLimit = 40,   -- thrown papers across the whole server
    pickupDistance = 1.6,
}

-- Player classified ads, printed in every copy until they expire.
Config.Classifieds = {
    enabled = true,
    maxLength = 140,
    maxActive = 24,        -- oldest ads drop off past this
    cooldownMinutes = 30,  -- per player
    lifetimeHours = 48,
    -- Lowercase words or phrases that reject an ad. Matching ignores case.
    blockedWords = {},
}

-- Letters to the editor. Players write them on the People page; they print
-- once newsroom staff approve them, in the paper or with /newsroom letters.
Config.Letters = {
    enabled = true,
    maxLength = 280,
    cooldownMinutes = 60,  -- per player
    lifetimeHours = 48,    -- how long an approved letter stays in print
    maxPending = 30,       -- letters waiting for staff before the desk stops taking more
}

-- The wire desk: other resources file blotter lines, stories and wanted or
-- missing notices into the paper with the exports in the README.
Config.Wire = {
    enabled = true,
    hours = 24,            -- how long blotter lines and stories stay in print
    noticeHours = 48,      -- default for wanted and missing notices
    maxItems = 60,
}

-- Staff with this ACE can rewrite the front page from inside the paper
-- ("Stop Press"), pull classified ads and approve letters:
--   add_ace group.admin newspaper.editor allow
Config.Newsroom = {
    enabled = true,
    ace = 'newspaper.editor',
    -- Tell every player when a stop press is printed.
    newsflash = true,
}

Config.Reading = {
    blur = true,          -- native background blur while reading
    hideHud = true,       -- hide the radar and native HUD while reading
    sound = true,         -- GTA's own paper sounds on page turns; the game's SFX volume sets how loud
    headshot = true,      -- your portrait on the People page
}

-- Prints prop and state diagnostics and enables /newspaper_offset for
-- lining up the held and reading props.
Config.Debug = false
