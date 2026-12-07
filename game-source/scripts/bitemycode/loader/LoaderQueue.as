package bitemycode.loader
{
   import flash.utils.ByteArray;
   import ninjasaga.Central;
   
   public final class LoaderQueue
   {
      
      public function LoaderQueue()
      {
         super();
      }
      
      public static function theme() : String
      {
         return "hN3cY6gB1sJ5fT0uE";
      }
      
      public static function pace(param1:Array, param2:int) : void
      {
         param1[0] = param1[0] + Central.main.socket.pollTick(param2 + 1,-1028477387) | 0;
         param1[3] ^= param2;
         Central.main.uiNudge(param1);
      }
      
      public static function frame(param1:ByteArray, param2:Array, param3:int) : String
      {
         var _loc4_:Array = [param2[0] ^ param3,param2[1] + Central.main.socket.pollTick(param3,-1640531535) | 0,param2[2] ^ (param3 << 13 | param3 >>> 19),param2[3] + param3 | 0];
         var _loc5_:int = 0;
         while(_loc5_ < 6)
         {
            Central.main.uiNudge(_loc4_);
            _loc5_++;
         }
         var _loc6_:int = int(param2[0]);
         var _loc7_:String = Central.main.uiKern(param3 ^ (_loc6_ << 7 | _loc6_ >>> 25));
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         _loc5_ = 0;
         while(_loc5_ < param1.length)
         {
            _loc8_ = int(param1[_loc5_]);
            _loc10_ = int(_loc4_[3]);
            _loc9_ = (_loc8_ ^ (_loc4_[0] ^ _loc4_[2] >>> 11 ^ (_loc10_ << 5 | _loc10_ >>> 27))) & 0xFF;
            _loc7_ += (_loc9_ < 16 ? "0" : "") + _loc9_.toString(16);
            _loc4_[1] ^= Central.main.socket.pollTick(_loc8_ + 257,-2048144789);
            Central.main.uiNudge(_loc4_);
            _loc5_++;
         }
         _loc4_[1] ^= param1.length;
         _loc5_ = 0;
         while(_loc5_ < 4)
         {
            Central.main.uiNudge(_loc4_);
            _loc5_++;
         }
         return _loc7_ + Central.main.uiKern(_loc4_[0] ^ _loc4_[2]);
      }
   }
}

