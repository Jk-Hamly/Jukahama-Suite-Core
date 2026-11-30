local addonName, ns = ...

-- The suite's shipped defaults: settings that start differently from each module's built-in
-- defaults, for every new install, every new profile made from scratch and every profile
-- reset.
-- Players' saved settings are never changed by this. Made in game: General page, "Export as
-- shipped defaults", whose text replaces this table. By module name, then setting.
ns.SHIPPED_DEFAULTS = {
  Auction = {
    statColumns = {
      ["Armor/Mail"] = {
        RESISTANCE0_NAME = true,
      },
      ["Armor/Mail/Chest"] = {
        RESISTANCE0_NAME = true,
      },
      ["Armor/Mail/Legs"] = {
        RESISTANCE0_NAME = true,
      },
      ["Armor/Mail/Shoulder"] = {
        ITEM_MOD_AGILITY_SHORT = true,
        ITEM_MOD_STRENGTH_SHORT = true,
        RESISTANCE0_NAME = true,
      },
      ["Armor/Mail/Waist"] = {
        RESISTANCE0_NAME = true,
      },
      ["Containers/Regular Bags"] = {
        BAG_SLOTS = true,
      },
      ["Weapons/One-Handed/Daggers"] = {
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = true,
      },
      ["Weapons/One-Handed/One-Handed Axes"] = {
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = true,
      },
    },
  },
  Map = {
    edgeIconInset = 80,
    fadeOpacity = 100,
    fadeWhileMoving = false,
    hideZoom = {
      addons = "region",
      travel = "continent",
    },
    iconSizes = {
      groupMembers = 10,
    },
    legend = {
      battlemasters = true,
      food = true,
      guildMasters = true,
      poisons = true,
      reagents = true,
      ridingTrainers = false,
      weaponMasters = false,
    },
    playerPointerSize = 180,
    playerRingSize = 163,
  },
  Misc = {
    addonDrawer = {
      angle = -138.08742293025,
      isLocked = true,
      scale = 100,
      showCount = false,
    },
    bagButton = {
      angle = -115.60885907183,
      isLocked = true,
      scale = 100,
      showFreeSlots = false,
    },
  },
  Trainer = {
    gridColumns = 2,
    listRows = 10,
    sortKey = "REQUIRED",
  },
  Vendor = {
    gridColumns = 2,
    listRows = 10,
    sortKey = "PRICE",
  },
}
