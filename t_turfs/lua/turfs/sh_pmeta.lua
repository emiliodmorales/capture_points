--Turf playermeta

local meta = FindMetaTable( "Player" );



function meta:InTurf( turf )
	local pos = self:GetPos();
	local radius = turf:GetRadius();
	if( pos:Distance( turf:GetPos() <= radius ) ) then
		return true;
	end;
end;



function meta:OwnsTurf( id )
	
end;



function meta:GetTurf()
	for _,turf in pairs( ents.FindByClass( "turf_point" ) ) do
		local radius = turf:GetRadius();
		local pos = self:GetPos();
		if( pos:Distance( turf:GetPos() ) <= radius ) then
			return turf;
		end;
	end;
end;



function meta:GetTurfID()

end;