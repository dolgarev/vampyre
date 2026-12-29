with Engine; use Engine;

package Test_Helpers is

   --  Build an empty map with a border wall and the player at the given
   --  position.  All other state fields are set to inactive defaults.
   function Empty_State
     (Player_Row, Player_Col : Integer) return Game_State;

   --  Append a living vampire to the state and place it on the map.
   --  The vampire gets the next free index in State.Vampires.
   procedure Add_Vampire
     (State : in out Game_State; Row, Col : Integer);

   procedure Set_Block (State : in out Game_State; Row, Col : Integer);
   procedure Clear_Cell (State : in out Game_State; Row, Col : Integer);

end Test_Helpers;
