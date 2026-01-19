local FindPly = FindMetaTable( "Player" )

if SERVER then
    util.AddNetworkString( "chat_message" )
	
	function MsgAll( ... ) -- Sends to all players.
	local Tbl = { ... }
		net.Start( "chat_message" )
			net.WriteTable( Tbl )
		net.Broadcast()
	end

    function FindPly:SendMsg( ... ) -- Direct chat print.
    local Tbl = { ... }
        net.Start( "chat_message" )
            net.WriteTable( Tbl )
        net.Send( self )
    end

elseif CLIENT then
    net.Receive( "chat_message", function( len, ply ) 
    local GetTbl = net.ReadTable()
        chat.AddText( unpack( GetTbl ) )
        chat.PlaySound()
    end )
end