--[[
	sh_init.lua
	Let them be
	Secured.
	Contained.
	and
	Protected.
]]--

Turf = {};
Turf.Libraries = {};
Turf.Stored = {};
local _Turf = Turf;
Turf = {};
local _TurfMT = {
	__index = function( table, key )
		local tab = _Turf[key];
		if( type( tab ) == "table" ) then
			if( tab.OnLoad ) then
				_Turf.Libraries[key] = true;
			end;
		end;
		return tab;
	end,
	__newindex = function( table, key, value )
		_Turf[key] = value;
		if( key == "OnLoad" ) then
			if( _Turf[key] ) then
				_Turf[key]( _Turf );
			end;
		end;
		if( type( value ) == "table" ) then
			if( value.OnLoad ) then
				_Turf.Libraries[key] = true;
			end;
		end;
	end
};
setmetatable( Turf, _TurfMT );

function Turf:HandleFile( path, file )
	local prefix = string.sub( file, 1, 2 );
	local fullPath = path .. file;
	--TEMP PRINT
	if( Turf.Debug ) then
		
	else
		print( "Turf | Handling File: " .. fullPath );
	end;

	if( SERVER ) then
		if( prefix ~= "sv" ) then
			AddCSLuaFile( fullPath );
		end;
		if( prefix ~= "cl" ) then
			include( fullPath );
		end;
	elseif( CLIENT ) then
		if( prefix ~= "sv" ) then
			include( fullPath );
		end;
	end;
	if( _Turf.TempLoad ) then
		local library = Turf[_Turf.TempLoad];
		if( library ) then
			if( library.OnLoad ) then
				library:OnLoad();
				_Turf.TempLoad = nil;
			end;
		end;
	end;
end;

function Turf:LoadLibraries()
	Turf:HandleFile( "turfs/config/", "sh_config.lua" );
	Turf:HandleFile( "turfs/", "cl_flatUI.lua" );
	Turf:HandleFile( "turfs/", "sh_debug.lua" );
	Turf:HandleFile( "turfs/", "sh_netmsg.lua" );
	Turf:HandleFile( "turfs/", "sh_hooks.lua" );
	Turf:HandleFile( "turfs/", "sh_pmeta.lua" );
end;

function Turf:CallOnLoads()
	for library,_ in pairs( self.Libraries ) do
		local library = self[library];
		library:OnLoad();
	end;
end;

function Turf:OnLoad()
	--Includes:
	self:LoadLibraries();
	self:CallOnLoads();
end;



--Get DarkRP Version
function Turf:DarkRPVersion()
	local version = GAMEMODE.Version;
	version = string.sub( version, 1, 5 );
	return version;
end;



function Turf:GetData( ent )
	local pos = ent:GetPos();
	local ang = ent:GetAngles();
	local radius = ent:GetRadius();
	local name = ent:GetTurfName();
	local id = ent:EntIndex();
	local color = ent:GetRadiusColor();
	local dataTable = {
		pos = pos,
		ang = ang,
		radius = radius,
		name = name,
		color = color,
		id = id,
		drawPlate = ( ent:GetRenderMode() == 0 )
	};
	dataTable.teams = {};

	-- Please...
	if not Turf.Config.UseCustomTeams then
		for id,name in pairs( self:GetDarkRPCategories() ) do
			dataTable.teams[name] = ent:GetAllowedTeam( name );
		end;
	else
		for name,_ in pairs(T_FACTIONS.TurfConfig.Teams) do
			dataTable.teams[name] = ent:GetAllowedTeam(name)
		end
	end

	return dataTable;
end;



function Turf:GetTeams()
	if( !Turf.Config.UseCustomTeams ) then
		return Turf:GetDarkRPCategories();
	else
		local teamTable = {};
		for name,_ in pairs( T_FACTIONS.TurfConfig.Teams ) do
			table.insert( teamTable, name );
		end;
		return teamTable;
	end;
end;



function Turf:GetDarkRPCategories()
	local cats = {};
	local categories = {};
	if( self:DarkRPVersion() == "2.6.0" ) then
		categories = RPExtraTeams;
	else
		categories = DarkRP.getCategories().jobs;
	end;
	for id,tab in pairs( categories ) do
		if( !table.HasValue( cats, tab.name ) ) then
			table.insert( cats, tab.name );
		end;
	end;
	return cats;
end;



function Turf:GetIDFromCategory( name )
	local cats = self:GetDarkRPCategories();
	for id,catName in pairs( cats ) do
		if( name == catName ) then
			return id;
		end;
	end;
end;



function Turf:GetCategoryFromID( id )
	local cats = self:GetDarkRPCategories();
	for checkID,name in pairs( cats ) do
		if( checkID == id ) then
			return name;
		end;
	end;
end;



function Turf:GetOwnedTurfs( client )
	local turfs = {};
	local clientTeam = "N/A";
	if( self:DarkRPVersion() == "2.6.0" ) then
		clientTeam = client:getJobTable().name;
	else
		clientTeam = client:getJobTable().faction;
	end;
	for _,turf in pairs( ents.FindByClass( "turf_point" ) ) do
		local teamID = turf:GetTeam();
		if( teamID == clientTeam ) then
			table.insert( turfs, turf );
		end;
	end;
	return turfs;
end;

/*
	HOOKS:
*/
function Turf.Hooks:DarkRPFinishedLoading()
	timer.Simple( 2, function()
		Turf:OnLoad();
	end );
end;
