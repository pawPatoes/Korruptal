SMODS.Achievement{
    key = "goober",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = {x=2,y=0},
    hidden_pos = {x=0,y=0},
    loc_txt = {
        name = "Goober is life",
        description = "Unlock all Goobers",
    },
    unlock_condition = function (self, args)
        local ok, result = pcall(function()
            if args.type == "discover_amount" then
                local goobers = 0
                local count = 0
                for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
                    if v.set == "Joker" then
                            goobers = Krp.local_add(goobers, 1, "+")
                        if v.unlocked == true then
                            count = Krp.local_add(count, 1, "+")
                        end
                    end
                end
                if goobers <= count then
                    return true
                end
            end
        end)
        return ok and result
    end,
}
SMODS.Achievement{
    key = "IS_THAT_A_REFERENCE",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 2, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "IS THAT A REFERENCE???",
        description = {
            "Use the solver",
            "spectral card"
        },
    },
    hidden_loc_txt = {
        name = "IS THAT A REFERENCE???",
        description = {
            "Use a special",
            "spectral card"
        },
    },
    hidden_text = true,
    unlock_condition = function(self, args)
        return args.type == "solver_reference" or false
    end,
}
SMODS.Achievement{
    key = "ultrakill",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "MR. FLARE SUCKEEERS!",
        description = {
            "Obtain and use",
            "the electric railcannon"
        },
    },
    hidden_loc_txt = {
        name = "???",
        description = {
            "Obtain and use",
            "a special joker"
        },
    },
    unlock_condition = function(self, args)
        return args.type == "use_railcannon" or false
    end
}
SMODS.Achievement{
    key = "math",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "Math is Fun",
        description = {
            "Win a run with",
            "non-newtonian deck"
        },
    },
    hidden_loc_txt = {
        name = "Math is Fun",
        description = {
            "Win a run with",
            "##############"
        },
    },
    unlock_condition = function(self, args)
        if (args.type == "win" and Krp.recursive(G, "GAME", "selected_back", "effect", "center", "key") == "b_krp_non_newton") or false then
            return true
        end
    end,
}
SMODS.Achievement{
    key = "cardsleeves",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 2, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "CardSleeves Enthusiast",
        description = {
            "Unlock all 3",
            "CardSleeves"
        },
    },
    hidden_loc_txt = {
        name = "CardSleeves Enthusiast",
        description = {
            "???"
        },
    },
    unlock_condition = function(self, args)
        local ok, result = pcall(function()
            if args.type == "discover_amount" or args.type == "win" then
                local sleeves = 0
                local count = 0
                for _, v in ipairs(G.P_CENTER_POOLS.Sleeve) do
                    if Krp.recursive(v, "mod", "id" ) == "korruptal" then
                            sleeves = Krp.local_add(sleeves, 1, "+")
                        if v:is_unlocked() then
                            count = Krp.local_add(count, 1, "+")
                        end
                    end
                end
                if sleeves <= count then
                    return true
                end
            end
        end)
        return ok and result
    end,
}
SMODS.Achievement{
    key = "pog",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    hidden_text = true,
    loc_txt = {
        name = "WHAT IS SUMMATION?!",
        description = {
            "Score 1 Million chips",
            "with Pog Goober"
        },
    },
    hidden_loc_txt = {
        name = "WHAT IS SUMMATION?!",
    },
    unlock_condition = function(self, args)
        ---@diagnostic disable-next-line: param-type-mismatch
        if args.type == "chip_score" and to_big(args.chips) >= to_big(1000000) and next(SMODS.find_card("j_krp_gbr_pog", false)) then
            return true
        end
    end,
}
SMODS.Achievement{
    key = "avengers",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "The Avengers",
        description = {
            "Hold Heart Goober, Pog Goober,",
            "Dreamachine, Distraught Goober",
            "o7 Goober, and Crying Goober",
            "at one time",
            "(HOW did u get this :sob:)"
        },
    },
    hidden_loc_txt = {
        name = "The Avengers",
        description = {
            "Hold Heart Goober, Pog Goober,",
            "Dreamachine, Distraught Goober",
            "o7 Goober, and Crying Goober",
            "at one time",
            "(Too evil to hide it :D)"
        },
    },
    unlock_condition = function(self, args)
        if args.type == "modify_jokers" then
            if
            next(SMODS.find_card("j_krp_gbr_heart", true)) and -- first time in my life i actually do lines for if (too long LOL)
            next(SMODS.find_card("j_krp_gbr_pog", true)) and
            next(SMODS.find_card("j_krp_dreamachine", true)) and
            next(SMODS.find_card("j_krp_gbr_o7", true)) and
            next(SMODS.find_card("j_krp_gbr_distraught", true)) and
            next(SMODS.find_card("j_krp_gbr_cry", true)) then
            return true
            end
        end
    end,
}
SMODS.Achievement{
    key = "pro_goober",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "Pro Goober",
        description = {
            "Redeem Goober Factory"
        },
    },
    hidden_loc_txt = {
        name = "Pro Goober",
        description = {
            "Redeem ???"
        },
    },
    unlock_condition = function(self, args)
    if args.type == "run_redeem" and G.GAME.used_vouchers["v_krp_goober_factory"] then
        return true
    end
end,
}
SMODS.Achievement{
    key = "useless",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "YOU USELESS DEFECTIVE-",
        description = {
            "Use railcannon to",
            "destroy dreamachine"
        },
    },
    hidden_loc_txt = {
        name = "YOU USELESS DEFECTIVE-",
        description = {
            "Destroy a defective joker",
            "by using a special joker"
        },
    },
    unlock_condition = function(self, args)
        return args.type == "kill_dreamachine" or false
    end,
}
SMODS.Achievement{
    key = "bro_thinks_he_is_in_ultrakill_wilted_rose", -- necessary name
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "Bro thinks he's in ULTRAKILL",
        description = {
            "Hold all railcannons",
            "at any one time"
        },
    },
    hidden_loc_txt = {
        name = "Bro thinks he's in ULTRAKILL",
        description = {
            "???"
        },
    },
    unlock_condition = function(self, args)
        if args.type == "modify_jokers" then
            local total = 0
            local have = {}
            for _, v in ipairs(G.P_CENTER_POOLS.Joker) do
                if Krp.recursive(v, "pools", "railcannon") then
                    total = Krp.local_add(total, 1, "+")
                end
            end
            for _, v in ipairs(G.jokers.cards) do
                if Krp.recursive(v, "config", "center", "pools", "railcannon") then
                    local key = tostring(v.config.center.key)
                    if not have[key] then
                        have[key] = true
                        have[#have + 1] = key
                    end
                end
            end
            return total == #have
        end
    end,
}
SMODS.Achievement{
    key = "brainfugd",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "BrainfuGD Pro",
        description = {
            "Have BrainFuGD output",
            "\"1987\" via BrainFuGD",
            "consumeable" -- consumeable frfr
        },
    },
    hidden_loc_txt = {
        name = "BrainFuGD Pro",
        description = {
            "Hint: Check the reference boxes"
        },
    },
    unlock_condition = function(self, args)
        return args.type == "brainfugd"
    end,
}
SMODS.Achievement{
    key = "schrodinger",
    order = 1,
    bypass_all_unlocked = true,
    atlas = "krp_achievements",
    pos = { x = 1, y = 0 },
    hidden_pos = { x = 0, y = 0 },
    loc_txt = {
        name = "Wasted Oppurtuinty",
        description = {
            "Hover over schrodinger's joker",
            "while it was at both states an once"
        },
    },
    hidden_loc_txt = {
        name = "Wasted Oppurtuinty",
        description = {
            "Hover over ??? while",
            "??? was in both states"
        },
    },
    unlock_condition = function(self, args)
        return args.type == "schrodinger" or false
    end,
}