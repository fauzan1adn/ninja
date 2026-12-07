package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedInsertionSortCmp(param1:SListNode, param2:Function, param3:Boolean = false) : SListNode
   {
      var _loc12_:* = undefined;
      var _loc4_:* = undefined;
      var _loc5_:* = 0;
      var _loc6_:* = 0;
      var _loc7_:* = undefined;
      var _loc8_:Array = [];
      var _loc9_:* = 0;
      var _loc10_:SListNode = param1;
      var _loc11_:SListNode = param1;
      while(_loc11_)
      {
         var _loc13_:*;
         _loc8_[_loc13_ = _loc12_ = _loc4_ = _loc9_++] = _loc11_.data;
         _loc11_ = _loc11_.next;
      }
      if(param3)
      {
         if(_loc9_ <= 1)
         {
            return _loc10_;
         }
         _loc6_ = 1;
         while(_loc6_ < _loc9_)
         {
            _loc7_ = _loc8_[_loc6_];
            _loc5_ = int(_loc6_);
            while(_loc5_ > 0 && param2(_loc8_[int(_loc5_ - 1)],_loc7_) < 0)
            {
               _loc8_[_loc5_] = _loc8_[int(_loc5_ - 1)];
               _loc5_--;
            }
            _loc8_[_loc5_] = _loc7_;
            _loc6_++;
         }
      }
      else
      {
         if(_loc9_ <= 1)
         {
            return _loc10_;
         }
         _loc6_ = 1;
         while(_loc6_ < _loc9_)
         {
            _loc7_ = _loc8_[_loc6_];
            _loc5_ = int(_loc6_);
            while(_loc5_ > 0 && param2(_loc8_[int(_loc5_ - 1)],_loc7_) > 0)
            {
               _loc8_[_loc5_] = _loc8_[int(_loc5_ - 1)];
               _loc5_--;
            }
            _loc8_[_loc5_] = _loc7_;
            _loc6_++;
         }
      }
      _loc11_ = _loc10_;
      _loc6_ = 0;
      while(_loc11_)
      {
         _loc11_.data = _loc8_[_loc6_++];
         _loc11_ = _loc11_.next;
      }
      return _loc10_;
   }
}

