--[[
	sh_debug.lua
	For all intensive debugging and printing purposes
]]--
Turf = Turf;
Turf.Debug = {};
Turf.Debug.TagTitle = "Turf";
Turf.Debug.TagSeparator = "|";
Turf.Debug.Colors = {
	TagText = Color( 255, 50, 50 ),
	Separator = Color( 200, 200, 0 )
};

function Turf.Debug:Print( message, color )
	local realm = "SH";
	if( SERVER and not CLIENT ) then
		realm = "SV";
	end;
	if( CLIENT and not SERVER ) then
		realm = "CL";
	end;
	MsgC( self.Colors.TagText, self.TagTitle .. "-" .. realm .. " " );
	MsgC( self.Colors.Separator, self.TagSeparator .. " " );
	MsgC( ( color or Color( 255, 255, 255 ) ), message .. "\n" );
end;