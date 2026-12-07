package ninja_saga_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol507")]
   public dynamic class arrow_target_857 extends MovieClip
   {
      
      public function arrow_target_857()
      {
         addFrameScript(0,this.frame1,14,this.frame15);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame15() : *
      {
         this.gotoAndPlay("show");
      }
   }
}

