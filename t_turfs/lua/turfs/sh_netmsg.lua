Turf.Nets = {};
local _TurfNets = Turf.Nets;
Turf.Nets = {};
local _TurfNetsMT = {
	__index = function( table, key, value )
		return _TurfNets[key];
	end,
	__newindex = function( table, key, value )
		_TurfNets[key] = value;
		Turf:RegisterNet( key, value );
	end
};
setmetatable( Turf.Nets, _TurfNetsMT );

if( SERVER ) then
	util.AddNetworkString( "Turf_NetMsg" );
end;

function Turf:RegisterNet( netName, func )
	
end;

function Turf:NetMessage( client, netMsg, ... )
	local tab = { ... }
	local clients = {};
	if( type( client ) == "string" ) then
		table.insert( tab, 1, netMsg );
		netMsg = client;
		client = nil;
		clients = player.GetAll();
	elseif( type( client ) == "table" ) then
		for k,v in pairs( client ) do
			if( type( v ) == "Player" ) then
				table.insert( clients, v );
			end;
		end;
	elseif( type( client ) == "Player" ) then
		clients = client;
	end;

	
		
	local types = {
		["Number"] = "Double",
		["NextBot"] = "Entity",
		["Player"] = "Entity",
		["NPC"] = "Entity",
		["Table"] = "Table"
	}
	net.Start( "Turf_NetMsg" );
		if( CLIENT ) then
			net.WriteEntity( LocalPlayer() );
		end;
		net.WriteString( netMsg );
		for k,v in pairs( tab ) do
			local typeName = type( v ):gsub("^%l", string.upper);
			if( types[typeName] ) then
				typeName = types[typeName];
			end;
			local func = net["Write" .. typeName];
			if( func ) then
				func( v );
			end;
		end;
	if( CLIENT ) then
		net.SendToServer();
	else
		net.Send( clients );
	end;
end;

function Turf.NetReceive()
	local client;
	if( SERVER ) then
		client = net.ReadEntity();
	end;
	local netMsg = net.ReadString();
	if( netMsg ) then
		local func = Turf.Nets[netMsg];
		if( func ) then
			
			if( SERVER ) then
				func( client );
			else
				func();
			end;
		end;
	end;
end;
net.Receive( "Turf_NetMsg", Turf.NetReceive );

