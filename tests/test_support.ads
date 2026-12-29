with Ada.Exceptions;

package Test_Support is
   procedure Start;
   procedure Assert (Condition : Boolean; Message : String);
   procedure Assert_Equal
     (Actual : Integer; Expected : Integer; Message : String);
   procedure Finish (Suite : String);
   procedure Report_Unexpected_Error
     (E : Ada.Exceptions.Exception_Occurrence);
end Test_Support;
