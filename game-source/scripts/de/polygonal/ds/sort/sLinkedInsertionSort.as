package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedInsertionSort(param1:SListNode, param2:Boolean = false) : SListNode
   {
      var _loc11_:* = undefined;
      var _loc3_:* = undefined;
      var _loc4_:* = 0;
      var _loc5_:Number = NaN;
      var _loc6_:Array = [];
      var _loc7_:* = 0;
      var _loc8_:SListNode = param1;
      var _loc9_:SListNode = param1;
      while(_loc9_)
      {
         var _loc12_:*;
         _loc6_[_loc12_ = _loc11_ = _loc3_ = _loc7_++] = _loc9_.data;
         _loc9_ = _loc9_.next;
      }
      if(_loc7_ <= 1)
      {
         return _loc8_;
      }
      var _loc10_:* = 1;
      while(_loc10_ < _loc7_)
      {
         _loc5_ = Number(_loc6_[_loc10_]);
         _loc4_ = int(_loc10_);
         while(_loc4_ > 0 && _loc6_[int(_loc4_ - 1)] > _loc5_)
         {
            _loc6_[_loc4_] = _loc6_[int(_loc4_ - 1)];
            _loc4_--;
         }
         _loc6_[_loc4_] = _loc5_;
         _loc10_++;
      }
      _loc9_ = _loc8_;
      _loc10_ = 0;
      while(_loc9_)
      {
         _loc9_.data = _loc6_[_loc10_++];
         _loc9_ = _loc9_.next;
      }
      return _loc8_;
   }
}

