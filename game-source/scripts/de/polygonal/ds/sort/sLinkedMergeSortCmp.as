package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedMergeSortCmp(param1:SListNode, param2:Function, param3:Boolean = false) : SListNode
   {
      var _loc4_:SListNode = null;
      var _loc5_:SListNode = null;
      var _loc6_:SListNode = null;
      var _loc7_:SListNode = null;
      var _loc8_:int = 0;
      var _loc9_:* = 0;
      var _loc10_:* = 0;
      var _loc11_:int = 0;
      if(!param1 || param2 == null)
      {
         return null;
      }
      var _loc12_:SListNode = param1;
      var _loc13_:* = 1;
      if(param3)
      {
         while(true)
         {
            _loc4_ = _loc12_;
            _loc12_ = _loc7_ = null;
            _loc8_ = 0;
            while(_loc4_)
            {
               _loc8_++;
               _loc11_ = 0;
               _loc9_ = 0;
               _loc5_ = _loc4_;
               while(_loc11_ < _loc13_)
               {
                  _loc9_++;
                  _loc5_ = _loc5_.next;
                  if(!_loc5_)
                  {
                     break;
                  }
                  _loc11_++;
               }
               _loc10_ = int(_loc13_);
               while(_loc9_ > 0 || Boolean(_loc10_ > 0) && Boolean(_loc5_))
               {
                  if(_loc9_ == 0)
                  {
                     _loc6_ = _loc5_;
                     _loc5_ = _loc5_.next;
                     _loc10_--;
                  }
                  else if(_loc10_ == 0 || !_loc5_)
                  {
                     _loc6_ = _loc4_;
                     _loc4_ = _loc4_.next;
                     _loc9_--;
                  }
                  else if(param2(_loc4_.data,_loc5_.data) >= 0)
                  {
                     _loc6_ = _loc4_;
                     _loc4_ = _loc4_.next;
                     _loc9_--;
                  }
                  else
                  {
                     _loc6_ = _loc5_;
                     _loc5_ = _loc5_.next;
                     _loc10_--;
                  }
                  if(_loc7_)
                  {
                     _loc7_.next = _loc6_;
                  }
                  else
                  {
                     _loc12_ = _loc6_;
                  }
                  _loc7_ = _loc6_;
               }
               _loc4_ = _loc5_;
            }
            _loc7_.next = null;
            if(_loc8_ <= 1)
            {
               break;
            }
            _loc13_ <<= 1;
         }
         return _loc12_;
      }
      while(true)
      {
         _loc4_ = _loc12_;
         _loc12_ = _loc7_ = null;
         _loc8_ = 0;
         while(_loc4_)
         {
            _loc8_++;
            _loc11_ = 0;
            _loc9_ = 0;
            _loc5_ = _loc4_;
            while(_loc11_ < _loc13_)
            {
               _loc9_++;
               _loc5_ = _loc5_.next;
               if(!_loc5_)
               {
                  break;
               }
               _loc11_++;
            }
            _loc10_ = int(_loc13_);
            while(_loc9_ > 0 || Boolean(_loc10_ > 0) && Boolean(_loc5_))
            {
               if(_loc9_ == 0)
               {
                  _loc6_ = _loc5_;
                  _loc5_ = _loc5_.next;
                  _loc10_--;
               }
               else if(_loc10_ == 0 || !_loc5_)
               {
                  _loc6_ = _loc4_;
                  _loc4_ = _loc4_.next;
                  _loc9_--;
               }
               else if(param2(_loc4_.data,_loc5_.data) <= 0)
               {
                  _loc6_ = _loc4_;
                  _loc4_ = _loc4_.next;
                  _loc9_--;
               }
               else
               {
                  _loc6_ = _loc5_;
                  _loc5_ = _loc5_.next;
                  _loc10_--;
               }
               if(_loc7_)
               {
                  _loc7_.next = _loc6_;
               }
               else
               {
                  _loc12_ = _loc6_;
               }
               _loc7_ = _loc6_;
            }
            _loc4_ = _loc5_;
         }
         _loc7_.next = null;
         if(_loc8_ <= 1)
         {
            break;
         }
         _loc13_ <<= 1;
      }
      return _loc12_;
   }
}

