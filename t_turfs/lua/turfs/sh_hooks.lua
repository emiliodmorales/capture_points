Turf.Hooks = {};
function Turf.Hooks:__newindex( hookType, func )
	/*
		Turf.Hooks[049] = {
			PlayerInitialSpawn = func,
			EntityTakeDamage = func
		}
	*/
	Turf:RegisterHook( hookType, func );
end;
setmetatable( Turf.Hooks, Turf.Hooks );


function Turf:RegisterHook( hookType, func )
	hook.Add( hookType, "Turf_" .. hookType, function( ... )
		return func( self, ... );
	end );
end;