package ninja_saga_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.desktop.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.globalization.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.sensors.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.engine.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1288")]
   public dynamic class PayConfirmMc_253 extends MovieClip
   {
      
      public var displayTxt:TextField;
      
      public var requireTxt:TextField;
      
      public var noBtn:SimpleButton;
      
      public var payBtn:MovieClip;
      
      public var priceMc:MovieClip;
      
      public function PayConfirmMc_253()
      {
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
         MovieClip(parent).onShowPayTokenConfirm();
      }
      
      internal function frame3() : *
      {
         stop();
         MovieClip(parent).onShowPayGoldConfirm();
      }
   }
}

