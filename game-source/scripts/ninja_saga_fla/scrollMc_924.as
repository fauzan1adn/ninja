package ninja_saga_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol480")]
   public dynamic class scrollMc_924 extends MovieClip
   {
      
      public var scroll_5:MovieClip;
      
      public var scroll_4:MovieClip;
      
      public var scroll_3:MovieClip;
      
      public var scroll_2:MovieClip;
      
      public var scroll_1:MovieClip;
      
      public function scrollMc_924()
      {
         addFrameScript(0,this.frame1,1,this.frame2);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame2() : *
      {
         this.stop();
      }
   }
}

