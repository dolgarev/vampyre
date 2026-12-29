with Ada.Command_Line;
with Ada.Text_IO; use Ada.Text_IO;

package body Test_Support is

   Failures : Natural := 0;

   procedure Start is
   begin
      Failures := 0;
   end Start;

   procedure Assert (Condition : Boolean; Message : String) is
   begin
      if Condition then
         Put_Line ("PASS: " & Message);
      else
         Failures := Failures + 1;
         Put_Line ("FAIL: " & Message);
      end if;
   end Assert;

   procedure Assert_Equal
     (Actual : Integer; Expected : Integer; Message : String)
   is
   begin
      if Actual = Expected then
         Put_Line ("PASS: " & Message);
      else
         Failures := Failures + 1;
         Put_Line
           ("FAIL: " & Message & " (expected " &
            Integer'Image (Expected) & ", got " &
            Integer'Image (Actual) & ")");
      end if;
   end Assert_Equal;

   procedure Finish (Suite : String) is
   begin
      if Failures = 0 then
         Put_Line ("All " & Suite & " tests passed.");
      else
         Put_Line
           (Suite & " tests failed: " & Natural'Image (Failures));
         Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      end if;
   end Finish;

   procedure Report_Unexpected_Error
     (E : Ada.Exceptions.Exception_Occurrence)
   is
   begin
      Put_Line
        ("Unexpected test error: " &
         Ada.Exceptions.Exception_Information (E));
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end Report_Unexpected_Error;

end Test_Support;
