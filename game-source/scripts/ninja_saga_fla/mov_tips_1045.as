package ninja_saga_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol230")]
   public dynamic class mov_tips_1045 extends MovieClip
   {
      
      public var lbl_tutorial_useskill:TextField;
      
      public var lbl_tutorial_skill:TextField;
      
      public var lbl_tutorial_charge:TextField;
      
      public var lbl_tutorial_run:TextField;
      
      public var lbl_tutorial_attack:TextField;
      
      public function mov_tips_1045()
      {
         addFrameScript(0,this.frame1);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

