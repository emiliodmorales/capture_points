if( SERVER ) then
	AddCSLuaFile();
	AddCSLuaFile( "turfs/cl_init.lua" );
	AddCSLuaFile( "turfs/sh_init.lua" );
	include( "turfs/sv_init.lua" );
else
	include( "turfs/cl_init.lua" );
end;