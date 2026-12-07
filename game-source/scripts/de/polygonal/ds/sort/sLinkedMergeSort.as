package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedMergeSort(param1:SListNode, param2:Boolean = false) : SListNode
   {
      var _loc3_:SListNode = null;
      var _loc4_:SListNode = null;
      var _loc5_:SListNode = null;
      var _loc6_:SListNode = null;
      var _loc7_:int = 0;
      var _loc8_:* = 0;
      var _loc9_:* = 0;
      var _loc10_:int = 0;
      if(!param1)
      {
         return null;
      }
      var _loc11_:SListNode = param1;
      var _loc12_:* = 1;
      if(param2)
      {
         while(true)
         {
            _loc3_ = _loc11_;
            _loc11_ = _loc6_ = null;
            _loc7_ = 0;
            while(_loc3_)
            {
               _loc7_++;
               _loc10_ = 0;
               _loc8_ = 0;
               _loc4_ = _loc3_;
               while(_loc10_ < _loc12_)
               {
                  _loc8_++;
                  _loc4_ = _loc4_.next;
                  if(!_loc4_)
                  {
                     break;
                  }
                  _loc10_++;
               }
               _loc9_ = int(_loc12_);
               while(_loc8_ > 0 || Boolean(_loc9_ > 0) && Boolean(_loc4_))
               {
                  if(_loc8_ == 0)
                  {
                     _loc5_ = _loc4_;
                     _loc4_ = _loc4_.next;
                     _loc9_--;
                  }
                  else if(_loc9_ == 0 || !_loc4_)
                  {
                     _loc5_ = _loc3_;
                     _loc3_ = _loc3_.next;
                     _loc8_--;
                  }
                  else if(_loc3_.data - _loc4_.data >= 0)
                  {
                     _loc5_ = _loc3_;
                     _loc3_ = _loc3_.next;
                     _loc8_--;
                  }
                  else
                  {
                     _loc5_ = _loc4_;
                     _loc4_ = _loc4_.next;
                     _loc9_--;
                  }
                  if(_loc6_)
                  {
                     _loc6_.next = _loc5_;
                  }
                  else
                  {
                     _loc11_ = _loc5_;
                  }
                  _loc6_ = _loc5_;
               }
               _loc3_ = _loc4_;
            }
            _loc6_.next = null;
            if(_loc7_ <= 1)
            {
               break;
            }
            _loc12_ <<= 1;
         }
         return _loc11_;
      }
      while(true)
      {
         _loc3_ = _loc11_;
         _loc11_ = _loc6_ = null;
         _loc7_ = 0;
         while(_loc3_)
         {
            _loc7_++;
            _loc10_ = 0;
            _loc8_ = 0;
            _loc4_ = _loc3_;
            while(_loc10_ < _loc12_)
            {
               _loc8_++;
               _loc4_ = _loc4_.next;
               if(!_loc4_)
               {
                  break;
               }
               _loc10_++;
            }
            _loc9_ = int(_loc12_);
            while(_loc8_ > 0 || Boolean(_loc9_ > 0) && Boolean(_loc4_))
            {
               if(_loc8_ == 0)
               {
                  _loc5_ = _loc4_;
                  _loc4_ = _loc4_.next;
                  _loc9_--;
               }
               else if(_loc9_ == 0 || !_loc4_)
               {
                  _loc5_ = _loc3_;
                  _loc3_ = _loc3_.next;
                  _loc8_--;
               }
               else if(_loc3_.data - _loc4_.data <= 0)
               {
                  _loc5_ = _loc3_;
                  _loc3_ = _loc3_.next;
                  _loc8_--;
               }
               else
               {
                  _loc5_ = _loc4_;
                  _loc4_ = _loc4_.next;
                  _loc9_--;
               }
               if(_loc6_)
               {
                  _loc6_.next = _loc5_;
               }
               else
               {
                  _loc11_ = _loc5_;
               }
               _loc6_ = _loc5_;
            }
            _loc3_ = _loc4_;
         }
         _loc6_.next = null;
         if(_loc7_ <= 1)
         {
            break;
         }
         _loc12_ <<= 1;
      }
      return _loc11_;
   }
}

