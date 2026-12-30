--!strict
-- Services
-- Packages
-- Modules
local Any = require(script.Any)
local Box = require(script.Box)
local Icosphere = require(script.Icosphere)
local RegularIcosahedron = require(script.RegularIcosahedron)

-- Types
export type Volume = Any.Volume
export type BoxVolume = Box.BoxVolume
export type RegularIcosahedronVolume = RegularIcosahedron.RegularIcosahedronVolume
export type IcosphereVolume = Icosphere.IcosphereVolume
-- Constants
-- Variables
-- References
-- Private Functions
-- Class
local Module = {}

Module.Any = Any
Module.Box = Box
Module.RegularIcosahedron = RegularIcosahedron
Module.Icosphere = Icosphere

return Module
