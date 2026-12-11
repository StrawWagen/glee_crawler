AddCSLuaFile()

-- A crawler's egg, sold as a bargain: a longer gestation, a tougher shell, and it can be carried.
-- Everything else, the cracking before it hatches included, is the crawler's egg.
DEFINE_BASECLASS( "evil_crawler_egg" )
ENT.Base        = "evil_crawler_egg"

ENT.PrintName   = "Weird Egg"
ENT.Author      = "StrawWagen"
ENT.Purpose     = "Hatches into a crawler when broken, or left long enough"
ENT.Spawnable   = false
ENT.Category    = "Hunter's Glee"
ENT.HatchAfter  = { min = 60 * 4, max = 60 * 8 } -- from when it's made, carried or not
ENT.EggHealth   = 150
ENT.NeverGlues  = true -- bought and carried, never laid up a wall

local glee_Carrying = terminator_Extras and terminator_Extras.glee_Carrying

if glee_Carrying then
    glee_Carrying.MakeCarryable( ENT, "glee_backpackable_weirdegg" )
    ENT.GleeUseActions = { glee_Carrying.PickUpAction }
    ENT.GleeTooHeavyToLift = true

end

if CLIENT and terminator_Extras and terminator_Extras.glee_CL_SetupSent then
    terminator_Extras.glee_CL_SetupSent( ENT, "glee_weird_egg", "materials/entities/glee_backpackable_weirdegg.png" )

end

if not SERVER then return end

function ENT:Initialize()
    BaseClass.Initialize( self )
    self:SetNW2Bool( "glee_IsSpectatable", true )

end

function ENT:EggTime()
    return math.Rand( self.HatchAfter.min, self.HatchAfter.max )

end

local function carrierWeapon( egg )
    return glee_Carrying and glee_Carrying.GetCarrierWeapon( egg )

end

-- Carried, the cracks punch the carrier's view instead of wobbling it
function ENT:OnCrack()
    local carrierWep = carrierWeapon( self )
    if not IsValid( carrierWep ) then return end

    local carrier = carrierWep:GetOwner()
    if IsValid( carrier ) then
        carrier:ViewPunch( Angle( math.Rand( -2, 2 ), math.Rand( -2, 2 ), 0 ) )

    end
    return true

end

-- Let go of it before it goes, hatched or broken
function ENT:OnEggGone()
    local carrierWep = carrierWeapon( self )
    if IsValid( carrierWep ) then
        carrierWep:ReleaseForHatch()

    end
end
